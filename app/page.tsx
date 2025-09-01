// app/page.tsx
export const dynamic = 'force-dynamic';
export const runtime = 'nodejs'; // ensure it's not edge

import { prisma } from '@/lib/prisma';
import type { User } from '@prisma/client';   // 👈 add this

import { createUser } from './actions';
import Image from 'next/image';

export default async function Home() {
  const users = await prisma.user.findMany();

  return (
    <div className="bg-white min-h-screen min-w-full text-black">
      <main className="flex flex-col gap-[32px] row-start-2 items-center sm:items-start">
        <h1 className="text-4xl font-bold">Users</h1>
        <ul className="list-disc ">
          {users.map((user) => (
            <li key={user.id}>{user.name ?? 'No name'}</li>
          ))}
        </ul>

        <form action={createUser}>
          <input
            className="border border-gray-300 p-2 rounded"
            type="text"
            name="name"
            required
            placeholder="Name"
          />
          <input
            className="border border-gray-300 p-2 rounded"
            type="email"
            name="email"
            required
            placeholder="Email"
          />
          <button className="bg-blue-500 text-white p-2 rounded" type="submit">
            Create User
          </button>
        </form>
      </main>

      <footer className="row-start-3 flex gap-[24px] flex-wrap items-center justify-center">
        <a
          className="flex items-center gap-2 hover:underline hover:underline-offset-4"
          href="https://nextjs.org"
          target="_blank"
          rel="noopener noreferrer"
        >
          <Image aria-hidden src="/globe.svg" alt="Globe icon" width={16} height={16} />
          Go to nextjs.org →
        </a>
      </footer>
    </div>
  );
}
